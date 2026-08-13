import React, { useState, useEffect } from 'react';
import { useParams, Link, useNavigate } from 'react-router-dom';
import { db, auth } from '../firebase';
import { doc, getDoc } from 'firebase/firestore';
import { onAuthStateChanged } from 'firebase/auth';
import { ArrowLeft, User, Mail, Phone, MapPin, Gift, Calendar, Loader2, Heart, Briefcase, Shield, Users, Sparkles, CheckCircle2, XCircle } from 'lucide-react';
import Navbar from '../components/Navbar';
import Footer from '../components/Footer';

const MemberDetails = () => {
  const { id } = useParams();
  const [member, setMember] = useState(null);
  const [loading, setLoading] = useState(true);
  const navigate = useNavigate();

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, (user) => {
      if (!user) navigate('/admin');
    });
    fetchMember();
    return () => unsubscribe();
  }, [id, navigate]);

  const fetchMember = async () => {
    try {
      const docRef = doc(db, 'members', id);
      const docSnap = await getDoc(docRef);
      if (docSnap.exists()) {
        setMember(docSnap.data());
      } else {
        console.log("No such document!");
      }
    } catch (err) {
      console.error("Error fetching member:", err);
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div className="admin-loader"><Loader2 className="spinner" size={40} /><p>Loading details...</p></div>;
  if (!member) return <div className="admin-content container"><p>Member not found.</p></div>;

  return (
    <div className="details-page">
      <Navbar />
      <main className="container">
        <div className="admin-nav-back">
          <Link to="/admin/members" className="back-link"><ArrowLeft size={18} /> Back to Members</Link>
        </div>

        <div className="details-card glass fade-in">
          <header className="details-header">
            <div className="header-title">
              <div className="member-initials" style={{ width: '60px', height: '60px', fontSize: '1.5rem' }}>
                {member.firstname?.[0]}{member.surname?.[0]}
              </div>
              <div>
                <h1 style={{ color: 'var(--primary)' }}>{member.title} {member.firstname} {member.surname}</h1>
                <span className="member-id">Member ID: {id}</span>
              </div>
            </div>
          </header>

          <div className="details-grid">
            <div className="detail-block">
              <h5>Full Name</h5>
              <p>{member.title} {member.firstname} {member.surname}</p>
            </div>
            <div className="detail-block">
              <h5>Email Address</h5>
              <p>{member.email || 'N/A'}</p>
            </div>
            <div className="detail-block">
              <h5>Phone Number</h5>
              <p>{member.phone_personal || 'N/A'}</p>
            </div>
            <div className="detail-block">
              <h5>Registration Date</h5>
              <p>{member.submittedAt?.toDate ? member.submittedAt.toDate().toLocaleDateString() : (member.submittedAt?.seconds ? new Date(member.submittedAt.seconds * 1000).toLocaleDateString() : 'N/A')}</p>
            </div>

            <div className="detail-block">
              <h5>Marital Status</h5>
              <p style={{ display: 'flex', alignItems: 'center', gap: '8px', fontWeight: '600' }}>
                <Heart size={16} color="var(--primary)" /> {member.marital_status || 'Not specified'}
              </p>
            </div>

            {member.spouse_name && (
              <div className="detail-block">
                <h5>Spouse Name (Wife/Husband)</h5>
                <p>{member.spouse_name}</p>
              </div>
            )}

            <div className="detail-block">
              <h5>Occupation</h5>
              <p style={{ display: 'flex', alignItems: 'center', gap: '8px', fontWeight: '600' }}>
                <Briefcase size={16} color="var(--primary)" /> {member.occupation || 'Not specified'}
              </p>
            </div>

            <div className="detail-block">
              <h5>Number of Children</h5>
              <p style={{ display: 'flex', alignItems: 'center', gap: '8px', fontWeight: '600' }}>
                <Users size={16} color="var(--primary)" /> {member.num_children ?? (member.children ? member.children.length : 0)}
              </p>
            </div>
          </div>

          {/* Children List (Nested directly under Marital / Family block) */}
          {member.children && member.children.length > 0 && (
            <div className="detail-block" style={{ marginBottom: '25px', background: 'rgba(248, 250, 252, 0.7)', padding: '16px', borderRadius: '12px', border: '1px solid var(--glass-border)' }}>
              <h5 style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '10px' }}>
                <Users size={18} color="var(--primary)" /> Children Details ({member.children.length})
              </h5>
              <div className="message-detail">
                <div style={{ display: 'flex', flexDirection: 'column', gap: '8px' }}>
                  {member.children.map((child, i) => (
                    <div key={i} style={{ display: 'flex', justifyContent: 'space-between', padding: '10px 14px', background: 'rgba(255,255,255,0.8)', borderRadius: '8px', border: '1px solid #e2e8f0' }}>
                      <span style={{ fontWeight: '600' }}>{i + 1}. {child.name || 'Unnamed'}</span>
                      <span style={{ color: 'var(--text-muted)' }}>Age: {child.age || 'N/A'}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}

          {/* Next of Kin */}
          <div className="detail-block" style={{ marginBottom: '25px' }}>
            <h5>Next of Kin</h5>
            <div className="message-detail">
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '20px' }}>
                <div>
                  <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', display: 'block' }}>Name</span>
                  <strong>{member.next_of_kin_name || 'N/A'}</strong>
                </div>
                <div>
                  <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', display: 'block' }}>Relationship</span>
                  <strong>{member.next_of_kin_relationship || 'N/A'}</strong>
                </div>
                <div>
                  <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', display: 'block' }}>Phone</span>
                  <strong>{member.next_of_kin_phone || 'N/A'}</strong>
                </div>
              </div>
            </div>
          </div>

          <div className="detail-block" style={{ marginBottom: '25px' }}>
            <h5>Residential Address</h5>
            <div className="message-detail">
              <p style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                <MapPin size={18} color="var(--primary)" /> {member.address || 'N/A'}
              </p>
            </div>
          </div>

          {/* SALVATION HISTORY */}
          <div className="detail-block" style={{ marginBottom: '20px', background: 'rgba(240, 249, 255, 0.6)', padding: '20px', borderRadius: '16px', border: '1px solid #bae6fd' }}>
            <h5 style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '1.1rem', color: 'var(--primary)', marginBottom: '15px' }}>
              <Sparkles size={20} color="var(--accent)" /> SALVATION HISTORY
            </h5>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))', gap: '15px', marginBottom: '15px' }}>
              {/* Born Again Info */}
              <div style={{ background: 'rgba(255,255,255,0.7)', padding: '12px 16px', borderRadius: '10px', border: '1px solid #e0f2fe' }}>
                <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', display: 'block', fontWeight: '600' }}>Born Again Status</span>
                <strong style={{ fontSize: '1rem', color: member.is_born_again === 'Yes' ? '#16a34a' : '#64748b' }}>
                  {member.is_born_again ? (member.is_born_again === 'Yes' ? '✓ Born Again (Yes)' : 'No') : 'Not specified'}
                </strong>
                {member.is_born_again === 'Yes' && (
                  <div style={{ marginTop: '8px', fontSize: '0.85rem' }}>
                    <div><strong>Date Received:</strong> {member.salvation_date || 'N/A'}</div>
                    <div><strong>Led By:</strong> {member.salvation_led_by || 'N/A'}</div>
                  </div>
                )}
              </div>

              {/* Baptism Info */}
              <div style={{ background: 'rgba(255,255,255,0.7)', padding: '12px 16px', borderRadius: '10px', border: '1px solid #e0f2fe' }}>
                <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', display: 'block', fontWeight: '600' }}>Water Baptism</span>
                <strong style={{ fontSize: '1rem', color: member.is_baptized === 'Yes' ? '#16a34a' : '#64748b' }}>
                  {member.is_baptized ? (member.is_baptized === 'Yes' ? '✓ Baptized (Yes)' : 'No') : 'Not specified'}
                </strong>
                {member.is_baptized === 'Yes' && (
                  <div style={{ marginTop: '8px', fontSize: '0.85rem' }}>
                    <div><strong>Baptized By:</strong> {member.baptized_by || 'N/A'}</div>
                    <div><strong>Date:</strong> {member.baptism_date || 'N/A'}</div>
                  </div>
                )}
              </div>
            </div>

            <div style={{ background: 'rgba(255,255,255,0.7)', padding: '14px 16px', borderRadius: '10px', border: '1px solid #e0f2fe' }}>
              <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)', display: 'block', fontWeight: '600', marginBottom: '4px' }}>
                Spiritual Gifts & Ministry Interests
              </span>
              <p style={{ margin: 0, fontWeight: '500' }}>
                {member.spiritual_gifts || 'No spiritual gifts or ministry interests specified.'}
              </p>
            </div>
          </div>
        </div>
      </main>
      <Footer />
    </div>
  );
};

export default MemberDetails;


